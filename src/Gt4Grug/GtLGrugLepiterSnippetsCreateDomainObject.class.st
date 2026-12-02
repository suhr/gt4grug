Class {
	#name : 'GtLGrugLepiterSnippetsCreateDomainObject',
	#superclass : 'Object',
	#instVars : [
		'pageUid',
		'status',
		'snippets'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetsCreateDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> pageUid [
	^ pageUid
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> pageUid: anObject [
	pageUid := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetsCreateDomainObject >> pageUidDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Page uid';
		accessor: #pageUid;
		beRequired
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> snippets [
	^ snippets
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> snippets: anObject [
	snippets := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetsCreateDomainObject >> snippetsDescription [
	<magritteDescription>

	^ MAToManyRelationDescription new
		label: 'Snippets';
		accessor: #snippets;
		classes: {GtLGrugLepiterSnippetDomainObject};
		beRequired
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> status [
	^ status
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetsCreateDomainObject >> status: anObject [
	status := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetsCreateDomainObject >> statusDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Status';
		accessor: #status;
		beRequired
]
